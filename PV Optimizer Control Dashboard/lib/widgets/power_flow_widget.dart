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
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
    _pulse = Tween<double>(
      begin: 0.2,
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
    final s = widget.system;
    final isWide =
        MediaQuery.of(context).size.width >= AppConstants.mobileBreakpoint;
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
              const Row(
                children: [
                  Icon(
                    Icons.account_tree_outlined,
                    size: 14,
                    color: AppColors.slate500,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'POWER FLOW',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate500,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
              Text(
                '${s.totalPvPower.toStringAsFixed(2)} W',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.neonGreen,
                ),
              ),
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
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // PV panels column
          Column(
            children: s.panels
                .map(
                  (p) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: _PvChip(panel: p),
                  ),
                )
                .toList(),
          ),
          _Arrow(flowing: flowing, pulse: _pulse.value, horizontal: true),
          _FlowNode(
            Icons.memory,
            'MPPT',
            '${s.mpptOutputPower.toStringAsFixed(2)} W',
            AppColors.cyan400,
          ),
          _Arrow(flowing: flowing, pulse: _pulse.value, horizontal: true),
          _FlowNode(
            Icons.battery_charging_full_outlined,
            'Battery',
            '${s.batterySOC.toStringAsFixed(0)}%',
            AppColors.green400,
            sub: '${s.batteryVoltage.toStringAsFixed(1)} V',
          ),
          _Arrow(flowing: flowing, pulse: _pulse.value, horizontal: true),
          _FlowNode(
            Icons.electrical_services_outlined,
            'Load',
            '${s.loadPower.toStringAsFixed(2)} W',
            AppColors.amber,
          ),
        ],
      ),
    );
  }

  // ── Vertical layout (mobile) ──────────────────────────────────────────────

  Widget _buildVertical(SystemModel s, bool flowing) {
    return Column(
      children: [
        // PV row
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: s.panels.map((p) => _PvChip(panel: p)).toList(),
        ),
        _Arrow(flowing: flowing, pulse: _pulse.value, horizontal: false),
        _FlowNode(
          Icons.memory,
          'MPPT',
          '${s.mpptOutputPower.toStringAsFixed(2)} W',
          AppColors.cyan400,
        ),
        _Arrow(flowing: flowing, pulse: _pulse.value, horizontal: false),
        _FlowNode(
          Icons.battery_charging_full_outlined,
          'Battery',
          '${s.batterySOC.toStringAsFixed(0)}%',
          AppColors.green400,
          sub: '${s.batteryVoltage.toStringAsFixed(1)} V',
        ),
        _Arrow(flowing: flowing, pulse: _pulse.value, horizontal: false),
        _FlowNode(
          Icons.electrical_services_outlined,
          'Load',
          '${s.loadPower.toStringAsFixed(2)} W',
          AppColors.amber,
        ),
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
          _SumStat(
            'Active',
            '${s.activePanelCount}/${s.panels.length}',
            AppColors.neonGreen,
          ),
          _vDivider(),
          _SumStat('Warning', '${s.warningPanelCount}', AppColors.amber),
          _vDivider(),
          _SumStat('Fault', '${s.faultPanelCount}', AppColors.red400),
          _vDivider(),
          _SumStat(
            'SOC',
            '${s.batterySOC.toStringAsFixed(0)}%',
            AppColors.cyan400,
          ),
          _vDivider(),
          _SumStat(
            'η',
            '${s.systemEfficiency.toStringAsFixed(0)}%',
            AppColors.purple600,
          ),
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
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 9,
            color: AppColors.slate500,
            letterSpacing: 0.5,
          ),
        ),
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
      case 'healthy':
        return AppColors.neonGreen;
      case 'warning':
        return AppColors.amber;
      case 'fault':
        return AppColors.red400;
      default:
        return AppColors.slate500;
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
          Text(
            panel.name as String,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: _color,
            ),
          ),
          Text(
            '${(panel.voltage as double).toStringAsFixed(2)} V',
            style: TextStyle(fontSize: 8, color: _color.withValues(alpha: 0.7)),
          ),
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
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              color: AppColors.slate500,
              letterSpacing: 0.5,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          if (sub != null)
            Text(
              sub!,
              style: TextStyle(
                fontSize: 9,
                color: color.withValues(alpha: 0.6),
              ),
            ),
        ],
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  final bool flowing, horizontal;
  final double pulse;
  const _Arrow({
    required this.flowing,
    required this.horizontal,
    required this.pulse,
  });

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
