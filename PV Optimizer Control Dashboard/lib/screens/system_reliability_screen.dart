import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../widgets/status_badge.dart';

class SystemReliabilityScreen extends StatelessWidget {
  const SystemReliabilityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide =
        MediaQuery.of(context).size.width >= AppConstants.mobileBreakpoint;

    return SingleChildScrollView(
      child: Column(
        children: [
          // Header
          _card(
            padding: isWide ? 24 : 16,
            child: isWide
                ? Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(spacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: const [
                              Text('System & Reliability', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.slate900)),
                              StatusBadge(status: BadgeStatus.stable),
                            ]),
                            const SizedBox(height: 4),
                            const Text('Controller health, fail-safe status, and system reliability metrics', style: TextStyle(color: AppColors.slate600)),
                          ],
                        ),
                      ),
                      Row(mainAxisSize: MainAxisSize.min, children: const [
                        Icon(Icons.shield_outlined, size: 20, color: AppColors.green600),
                        SizedBox(width: 8),
                        Text('All systems operational', style: TextStyle(fontSize: 14, color: AppColors.slate600)),
                      ]),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: const [
                        Expanded(child: Text('System & Reliability', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.slate900))),
                        StatusBadge(status: BadgeStatus.stable, small: true),
                      ]),
                      const SizedBox(height: 6),
                      Row(children: const [
                        Icon(Icons.shield_outlined, size: 16, color: AppColors.green600),
                        SizedBox(width: 6),
                        Text('All systems operational', style: TextStyle(fontSize: 12, color: AppColors.slate600)),
                      ]),
                    ],
                  ),
          ),
          const SizedBox(height: 16),

          // System Status Cards
          _grid(cols: isWide ? 4 : 2, spacing: isWide ? 16 : 8, children: [
            _statusCard(Icons.check_circle_outline, AppColors.green600, AppColors.green50, isWide ? 'Controller' : 'Control', 'Healthy', const StatusBadge(status: BadgeStatus.healthy, small: true), isWide),
            _statusCard(Icons.monitor_heart_outlined, AppColors.green600, AppColors.green50, 'Matrix', 'Optimal', Text('42,847 cycles', style: TextStyle(fontSize: isWide ? 12 : 10, color: AppColors.slate600)), isWide),
            _statusCard(Icons.shield_outlined, AppColors.green600, AppColors.green50, 'Fail-Safe', 'Ready', const StatusBadge(status: BadgeStatus.active, small: true), isWide),
            _statusCard(Icons.bolt, AppColors.blue600, AppColors.blue50, 'Optimize', 'Adaptive', const StatusBadge(status: BadgeStatus.optimizing, small: true), isWide),
          ]),
          const SizedBox(height: 16),

          // Fail-Safe Modes
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: const [
                  Icon(Icons.shield_outlined, size: 20, color: AppColors.green600),
                  SizedBox(width: 12),
                  Text('Fail-Safe & Self-Healing Modes', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.slate900)),
                ]),
                const SizedBox(height: 16),
                _grid(cols: isWide ? 2 : 1, spacing: 16, children: [
                  _failSafeCard('Automatic Bypass', 'Isolates faulty panels to maintain array operation', 'ready', '09:15 today'),
                  _failSafeCard('Degradation Compensation', 'Adjusts topology for aging panel performance', 'active', '13:42 today'),
                  _failSafeCard('Hot-Spot Prevention', 'Monitors temperature and prevents thermal damage', 'ready', 'Never'),
                  _failSafeCard('Emergency Shutdown', 'Safe shutdown on critical fault detection', 'ready', 'Never'),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Multi-Objective Optimization
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Multi-Objective Optimization', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.slate900)),
                const SizedBox(height: 16),
                _grid(cols: isWide ? 3 : 1, spacing: 16, children: [
                  _objCard(Icons.bolt, AppColors.blue600, AppColors.blue50, AppColors.blue200, 'Power Maximization', 'Priority: High', 'Topology optimized for maximum output', AppColors.blue900, AppColors.blue700),
                  _objCard(Icons.monitor_heart_outlined, AppColors.orange600, AppColors.orange50, AppColors.orange200, 'Thermal Management', 'Balanced', 'Hot-spot prevention active', AppColors.orange900, AppColors.orange700),
                  _objCard(Icons.refresh, AppColors.purple600, AppColors.purple50, AppColors.purple200, 'Switch Lifetime', 'Optimized', 'Load balancing enabled', AppColors.purple900, AppColors.purple700),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Event Timeline
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text('System Event Timeline', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.slate900)),
                    Text('Last 24 hours', style: TextStyle(fontSize: 14, color: AppColors.slate600)),
                  ],
                ),
                const SizedBox(height: 16),
                ..._buildTimeline(),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // System Intelligence + Reliability Metrics
          _grid(cols: isWide ? 2 : 1, spacing: 16, children: [
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Active Intelligence Features', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.slate900)),
                  const SizedBox(height: 16),
                  ...['Topology-Aware MPPT', 'Switch Lifetime Balancing', 'Grid/Battery-Aware Mode', 'Hot-Spot Prevention', 'Real-Time Fault Detection']
                      .map((f) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: AppColors.slate50, borderRadius: BorderRadius.circular(8)),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(f, style: const TextStyle(fontSize: 14, color: AppColors.slate700)),
                                  const StatusBadge(status: BadgeStatus.active, small: true),
                                ],
                              ),
                            ),
                          )),
                ],
              ),
            ),
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Reliability Metrics', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.slate900)),
                  const SizedBox(height: 16),
                  _progressMetric('System Uptime', '99.8%', 0.998),
                  const SizedBox(height: 16),
                  _progressMetric('Self-Healing Success Rate', '100%', 1.0),
                  const SizedBox(height: 16),
                  _simpleMetric('Fault Response Time', '< 50ms', 'Average detection to action'),
                  const SizedBox(height: 16),
                  _simpleMetric('Mean Time Between Failures', '847 hrs', 'Across all components'),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _statusCard(IconData icon, Color iconColor, Color iconBg, String label, String value, Widget bottom, bool isWide) {
    return _card(
      padding: isWide ? 24 : 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: isWide ? 40 : 32, height: isWide ? 40 : 32,
              decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, size: isWide ? 20 : 16, color: iconColor),
            ),
            SizedBox(width: isWide ? 12 : 8),
            Expanded(child: Text(label, style: TextStyle(fontSize: isWide ? 14 : 11, color: AppColors.slate600), overflow: TextOverflow.ellipsis)),
          ]),
          SizedBox(height: isWide ? 8 : 6),
          Text(value, style: TextStyle(fontSize: isWide ? 24 : 18, fontWeight: FontWeight.bold, color: AppColors.slate900)),
          SizedBox(height: isWide ? 4 : 2),
          bottom,
        ],
      ),
    );
  }

  Widget _failSafeCard(String name, String desc, String status, String lastActivated) {
    final isActive = status == 'active';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isActive ? AppColors.green50 : AppColors.slate50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isActive ? AppColors.green300 : AppColors.slate200, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.slate900)),
                    const SizedBox(height: 4),
                    Text(desc, style: const TextStyle(fontSize: 14, color: AppColors.slate600)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.green200 : AppColors.slate200,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 8, height: 8, decoration: BoxDecoration(color: isActive ? AppColors.green600 : AppColors.slate600, shape: BoxShape.circle)),
                    const SizedBox(width: 4),
                    Text(
                      isActive ? 'ACTIVE' : 'READY',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: isActive ? AppColors.green800 : AppColors.slate700),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 12, color: AppColors.slate600),
              children: [
                const TextSpan(text: 'Last activated: '),
                TextSpan(text: lastActivated, style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.slate900)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _objCard(IconData icon, Color iconColor, Color bg, Color border, String label, String value, String sub, Color valueColor, Color subColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 16, color: iconColor),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.slate900)),
          ]),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: valueColor)),
          const SizedBox(height: 4),
          Text(sub, style: TextStyle(fontSize: 12, color: subColor)),
        ],
      ),
    );
  }

  List<Widget> _buildTimeline() {
    final events = [
      _SysEvent('13:42:15', 'Panel S-788 degradation detected', 'warning', 'Topology reconfigured to bypass panel', 'Success - minimal power loss'),
      _SysEvent('13:42:18', 'Self-healing sequence initiated', 'info', 'Switched to degradation-aware mode', 'Active - compensating for degraded panel'),
      _SysEvent('11:23:07', 'Partial shading detected on Row 1', 'warning', 'Topology switched to hybrid mode', 'Success - 14% power recovery'),
      _SysEvent('09:15:42', 'Panel S-795 went offline', 'fault', 'Fail-safe activated, panel bypassed', 'Success - array stability maintained'),
      _SysEvent('08:30:21', 'System startup complete', 'success', 'All systems nominal', 'Operational'),
    ];

    return events.asMap().entries.map((entry) {
      final idx = entry.key;
      final event = entry.value;
      IconData icon;
      Color color, bg, border;

      switch (event.severity) {
        case 'success':
          icon = Icons.check_circle_outline;
          color = AppColors.green600;
          bg = AppColors.green50;
          border = AppColors.green200;
          break;
        case 'warning':
          icon = Icons.warning_amber_rounded;
          color = AppColors.yellow600;
          bg = AppColors.yellow50;
          border = AppColors.yellow200;
          break;
        case 'fault':
          icon = Icons.cancel_outlined;
          color = AppColors.red600;
          bg = AppColors.red50;
          border = AppColors.red200;
          break;
        default:
          icon = Icons.monitor_heart_outlined;
          color = AppColors.blue600;
          bg = AppColors.blue50;
          border = AppColors.blue200;
      }

      BadgeStatus badgeStatus;
      if (event.severity == 'success') {
        badgeStatus = BadgeStatus.healthy;
      } else if (event.severity == 'warning') {
        badgeStatus = BadgeStatus.warning;
      } else if (event.severity == 'fault') {
        badgeStatus = BadgeStatus.fault;
      } else {
        badgeStatus = BadgeStatus.info;
      }

      return Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: bg,
                    shape: BoxShape.circle,
                    border: Border.all(color: border, width: 2),
                  ),
                  child: Icon(icon, size: 20, color: color),
                ),
                if (idx < events.length - 1)
                  Container(width: 2, height: 40, color: AppColors.slate200),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(event.event, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.slate900)),
                              const SizedBox(height: 4),
                              Text(event.time, style: const TextStyle(fontSize: 12, color: AppColors.slate600)),
                            ],
                          ),
                        ),
                        StatusBadge(status: badgeStatus, small: true),
                      ],
                    ),
                    const SizedBox(height: 8),
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(fontSize: 14, color: AppColors.slate700),
                        children: [
                          const TextSpan(text: 'Action: ', style: TextStyle(fontWeight: FontWeight.w500)),
                          TextSpan(text: event.action),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(fontSize: 14, color: AppColors.slate700),
                        children: [
                          const TextSpan(text: 'Outcome: ', style: TextStyle(fontWeight: FontWeight.w500)),
                          TextSpan(text: event.outcome),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  Widget _progressMetric(String label, String value, double progress) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 14, color: AppColors.slate600)),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.slate900)),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 8,
          decoration: BoxDecoration(color: AppColors.slate200, borderRadius: BorderRadius.circular(4)),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: progress,
            child: Container(decoration: BoxDecoration(color: AppColors.green600, borderRadius: BorderRadius.circular(4))),
          ),
        ),
      ],
    );
  }

  Widget _simpleMetric(String label, String value, String sub) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 14, color: AppColors.slate600)),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.slate900)),
          ],
        ),
        const SizedBox(height: 4),
        Text(sub, style: const TextStyle(fontSize: 12, color: AppColors.slate600)),
      ],
    );
  }

  static Widget _card({required Widget child, double padding = 24}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.slate200)),
      child: child,
    );
  }

  static Widget _grid({required int cols, required double spacing, required List<Widget> children}) {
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
      rows.add(Row(crossAxisAlignment: CrossAxisAlignment.start, children: rowChildren));
    }
    return Column(children: rows);
  }
}

class _SysEvent {
  final String time, event, severity, action, outcome;
  _SysEvent(this.time, this.event, this.severity, this.action, this.outcome);
}
