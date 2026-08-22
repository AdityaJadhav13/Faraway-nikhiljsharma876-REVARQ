import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../models/system_event.dart';

/// Collapsible alerts & event log — driven by [SystemEvent] objects produced
/// exclusively by [SystemProvider].  Widgets never generate event data.
class AlertsCard extends StatefulWidget {
  final List<SystemEvent> events;
  const AlertsCard({super.key, required this.events});

  @override
  State<AlertsCard> createState() => _AlertsCardState();
}

class _AlertsCardState extends State<AlertsCard> {
  bool _expanded = true; // open by default so operators notice faults

  @override
  Widget build(BuildContext context) {
    final events = widget.events.take(10).toList();
    final badgeColor = _badgeColor(events);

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
                  const Icon(
                    Icons.notifications_outlined,
                    size: 14,
                    color: AppColors.slate500,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'ALERTS & EVENTS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate500,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const Spacer(),
                  if (events.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${events.length}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: badgeColor,
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(
                      Icons.keyboard_arrow_down,
                      size: 18,
                      color: AppColors.slate500,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Event list
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 250),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: events.isEmpty
                ? const Padding(
                    padding: EdgeInsets.only(left: 16, right: 16, bottom: 12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 13,
                          color: AppColors.neonGreen,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'All systems nominal',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.slate300,
                          ),
                        ),
                      ],
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.only(
                      left: 16,
                      right: 16,
                      bottom: 12,
                    ),
                    child: Column(
                      children: events.map((e) => _EventRow(event: e)).toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Color _badgeColor(List<SystemEvent> evts) {
    if (evts.any(
      (e) =>
          e.severity == EventSeverity.critical ||
          e.severity == EventSeverity.fault,
    )) {
      return AppColors.red400;
    }
    if (evts.any((e) => e.severity == EventSeverity.warning)) {
      return AppColors.amber;
    }
    return AppColors.neonGreen;
  }
}

// ── Event row ─────────────────────────────────────────────────────────────────

class _EventRow extends StatelessWidget {
  final SystemEvent event;
  const _EventRow({required this.event});

  @override
  Widget build(BuildContext context) {
    final color = _severityColor(event.severity);
    final icon = _severityIcon(event.severity);
    final diff = DateTime.now().difference(event.timestamp);
    final ts = diff.inSeconds < 60
        ? '${diff.inSeconds}s ago'
        : diff.inMinutes < 60
        ? '${diff.inMinutes}m ago'
        : '${diff.inHours}h ago';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 13, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.slate300,
                  ),
                ),
                if (event.detail != null)
                  Text(
                    event.detail!,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.slate500,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            ts,
            style: const TextStyle(fontSize: 10, color: AppColors.slate600),
          ),
        ],
      ),
    );
  }

  static Color _severityColor(EventSeverity s) {
    switch (s) {
      case EventSeverity.critical:
        return AppColors.red400;
      case EventSeverity.fault:
        return AppColors.red400;
      case EventSeverity.warning:
        return AppColors.amber;
      case EventSeverity.info:
        return AppColors.slate400;
    }
  }

  static IconData _severityIcon(EventSeverity s) {
    switch (s) {
      case EventSeverity.critical:
        return Icons.emergency;
      case EventSeverity.fault:
        return Icons.bolt_outlined;
      case EventSeverity.warning:
        return Icons.warning_amber_outlined;
      case EventSeverity.info:
        return Icons.info_outline;
    }
  }
}
